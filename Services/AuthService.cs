using Microsoft.AspNetCore.Identity;

namespace BlazorIdentityApp.Services
{
    public class AuthService
    {
        private readonly SignInManager<IdentityUser> _signInManager;

        public AuthService(SignInManager<IdentityUser> signInManager)
        {
            _signInManager = signInManager;
        }

        public async Task<SignInResult> LoginAsync(string email, string password)
        {
            return await _signInManager.PasswordSignInAsync(email, password, isPersistent: true, lockoutOnFailure: false);
        }

        public async Task LogoutAsync() => await _signInManager.SignOutAsync();
    }
}
