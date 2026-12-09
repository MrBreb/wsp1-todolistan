require 'debug'
require "awesome_print"

class App < Sinatra::Base
    register Sinatra::Reloader

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end

    get '/layout' do
        erb(:'/layout')
    end


    get '/todos' do      
        @todos = db.execute('SELECT * FROM todos')  
        ap @todos
        erb(:'todos/index')
    end

    get '/todos/:id/change' do |id|
        @todo = db.execute('SELECT * FROM todos WHERE id =?', id).first
        erb(:'todos/change')
    end

    post '/todos' do
        name = params[:name]
        description = params[:description]
        private = params[:private]
        @todo = db.execute('INSERT INTO todos (name, description, private) VALUES (? ,?, ?)', [name, description, private]).first
        redirect("/todos")
    end

    post '/todos/:id/change' do |id|
        name = params[:name]
        description = params[:description]
        db.execute("UPDATE todos SET name =?, description =? WHERE id =?", [name, description, id])
        redirect("/todos")
    end

    post '/todos/:id/delete' do |id|
        db.execute("DELETE FROM todos WHERE id =?", id)
        redirect("/todos")
    end

    post '/todos/:id/change_completed_state' do |id|
        if db.execute('SELECT * FROM todos WHERE id =?', id).first["completed"] == 1
            new_state = 0 #ny state på completed
        else
            new_state = 1
        end
        db.execute("UPDATE todos SET completed =? WHERE id =?", [new_state, id])
        redirect("/todos")
    end
end
