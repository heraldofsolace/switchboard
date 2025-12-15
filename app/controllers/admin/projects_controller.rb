module Admin
  class ProjectsController < BaseController
    def index
      @projects = @current_account.projects
    end

    def show
      @project = @current_account.projects.find(params[:id])
      @environments = @project.environments.active
    end

    def new
      @project = @current_account.projects.new
    end

    def create
      @project = @current_account.projects.new(project_params)

      if @project.save
        redirect_to admin_project_path(@project),
          notice: "Project created",
          status: :see_other
      else
        render :new, status: :unprocessable_entity
      end
    end

    private

    def project_params
      params.require(:project).permit(:name, :key)
    end
  end
end
