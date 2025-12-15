module Admin
  class ProjectsController < BaseController
    def index
      @projects = @current_account.projects
    end

    def show
      @project = @current_account.projects.find(params[:id])
      @environments = @project.environments.active
    end
  end
end
