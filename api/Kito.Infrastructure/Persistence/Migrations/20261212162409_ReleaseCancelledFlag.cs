using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Kito.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class ReleaseCancelledFlag : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "CodeWasCancelled",
                table: "Releases",
                type: "boolean",
                nullable: false,
                defaultValue: false);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "CodeWasCancelled",
                table: "Releases");
        }
    }
}
