require 'rails_helper'

RSpec.describe Account, type: :model do
  describe 'validations' do
    it 'validates presence of name' do
      account = build(:account, name: nil)
      expect(account).not_to be_valid
      expect(account.errors[:name]).to include("can't be blank")
    end

    it 'validates presence of slug' do
      account = build(:account, slug: nil)
      expect(account).not_to be_valid
      expect(account.errors[:slug]).to include("can't be blank")
    end

    it 'validates uniqueness of slug' do
      create(:account, slug: 'test-slug')
      duplicate_account = build(:account, slug: 'test-slug')
      expect(duplicate_account).not_to be_valid
      expect(duplicate_account.errors[:slug]).to include('has already been taken')
    end
  end

  describe 'associations' do
    it 'has many users' do
      account = create(:account)
      user1 = create(:user, account: account)
      user2 = create(:user, account: account)

      expect(account.users).to include(user1, user2)
    end

    it 'has many projects' do
      account = create(:account)
      project1 = create(:project, account: account)
      project2 = create(:project, account: account)

      expect(account.projects).to include(project1, project2)
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:account)).to be_valid
    end
  end

  describe 'slug uniqueness' do
    let!(:existing_account) { create(:account, slug: 'test-slug') }

    it 'does not allow duplicate slugs' do
      duplicate_account = build(:account, slug: 'test-slug')
      expect(duplicate_account).not_to be_valid
      expect(duplicate_account.errors[:slug]).to include('has already been taken')
    end

    it 'allows different slugs' do
      new_account = build(:account, slug: 'different-slug')
      expect(new_account).to be_valid
    end
  end

  describe 'dependent destroy' do
    let(:account) { create(:account) }

    context 'when account is destroyed' do
      it 'destroys associated users' do
        user = create(:user, account: account)
        expect { account.destroy }.to change { User.count }.by(-1)
        expect(User.exists?(user.id)).to be false
      end

      it 'destroys associated projects' do
        project = create(:project, account: account)
        expect { account.destroy }.to change { Project.count }.by(-1)
        expect(Project.exists?(project.id)).to be false
      end

      it 'destroys all associated users and projects' do
        create_list(:user, 2, account: account)
        create_list(:project, 2, account: account)

        expect { account.destroy }.to change { User.count }.by(-2)
          .and change { Project.count }.by(-2)
      end
    end
  end

  describe 'slug format' do
    it 'accepts valid slug formats' do
      valid_slugs = ['test-account', 'test_account', 'test123', 'test-123-account']
      
      valid_slugs.each do |slug|
        account = build(:account, slug: slug)
        expect(account).to be_valid, "Expected slug '#{slug}' to be valid"
      end
    end
  end

  describe 'name validation' do
    it 'requires a name' do
      account = build(:account, name: nil)
      expect(account).not_to be_valid
      expect(account.errors[:name]).to include("can't be blank")
    end

    it 'accepts valid names' do
      account = build(:account, name: 'My Company')
      expect(account).to be_valid
    end
  end
end
