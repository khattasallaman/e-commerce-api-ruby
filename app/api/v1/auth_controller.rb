class Api::V1::AuthController < ApplicationController
  def signup
    @user = User.new(user_params)

    if @user.save
      token = JwtService.encode({ user_id: @user.id})
      render json: {
        user: @user.as_json(except: [:password_digest]),
        token: token
      }, status: :created
    else
      render json: {
        error: @user.errors
      }, status: :unprocessable_entity
    end
  end


  def login
    @user = User.find_by(email: params[:email])
    if @user&.authenticate(params[:password])
      token = JwtService(encode({ user_id: @user.id}))
      render json: {
        user: @user.as_json(except: [:password_digest]),
        token: token
      }, status: :ok

    else
      render json: {
        error: "Invalid email or password"
      }, status: :unauthorized
    end
  end


  def logout
    render json: {
      message: "Logged out successfully"
    }
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :phone, :address, :role)
  end
end