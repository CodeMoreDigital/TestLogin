# === CONFIGURACIÓN ===
$repoUrl = "https://github.com/CodeMoreDigital/TestLogin.git"
$projectName = "BlazorIdentityApp"

# === CREAR PROYECTO ===
dotnet new blazorserver -n $projectName --framework net9.0

# Entrar a la carpeta del proyecto
Set-Location $projectName

# Agregar paquetes necesarios
dotnet add package Microsoft.EntityFrameworkCore.SqlServer
dotnet add package Microsoft.EntityFrameworkCore.Tools
dotnet add package Microsoft.AspNetCore.Identity.EntityFrameworkCore

# === REEMPLAZAR ARCHIVOS CON EL CÓDIGO PERSONALIZADO ===

# Program.cs
@"
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using BlazorIdentityApp.Data;
using BlazorIdentityApp.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

builder.Services.AddDefaultIdentity<IdentityUser>(options =>
{
    options.SignIn.RequireConfirmedAccount = false;
})
.AddEntityFrameworkStores<ApplicationDbContext>();

builder.Services.AddRazorPages();
builder.Services.AddServerSideBlazor();

builder.Services.AddScoped<AuthService>();

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
app.MapBlazorHub();
app.MapFallbackToPage("/_Host");

app.Run();
"@ | Set-Content -Path "Program.cs" -Encoding UTF8

# Crear carpeta Data y agregar ApplicationDbContext.cs
New-Item -ItemType Directory -Force -Path "Data"
@"
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace BlazorIdentityApp.Data
{
    public class ApplicationDbContext : IdentityDbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options)
        {
        }
    }
}
"@ | Set-Content -Path "Data/ApplicationDbContext.cs" -Encoding UTF8

# Crear carpeta Services y agregar AuthService.cs
New-Item -ItemType Directory -Force -Path "Services"
@"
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
"@ | Set-Content -Path "Services/AuthService.cs" -Encoding UTF8

# Crear Index.razor protegido
New-Item -ItemType Directory -Force -Path "Pages"
@"
@page \"/\"
@attribute [Authorize]

<PageTitle>Inicio</PageTitle>

<h3>Bienvenido @context.User.Identity?.Name</h3>

<p>Solo puedes ver esto si has iniciado sesión ✅</p>

<button @onclick=\"Logout\">Cerrar Sesión</button>

@code {
    [Inject] AuthService AuthService { get; set; } = default!;
    [Inject] NavigationManager Nav { get; set; } = default!;

    private async Task Logout()
    {
        await AuthService.LogoutAsync();
        Nav.NavigateTo(\"Identity/Account/Login\");
    }
}
"@ | Set-Content -Path "Pages/Index.razor" -Encoding UTF8

# === SUBIR A GITHUB ===
git init
git branch -M main
git remote add origin $repoUrl
git add .
git commit -m "Proyecto inicial Blazor Server con Identity"
git push -u origin main
